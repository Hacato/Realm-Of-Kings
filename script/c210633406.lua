-- Puella Magi Witch - Ophelia
local s, id = GetID()
local CARD_KYOKO_SAKURA=210633305
local function addWitchProcedure(c,filter,selfdesc,oppdesc)
 local e=Effect.CreateEffect(c)
 e:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetCode(EFFECT_SPSUMMON_CONDITION)
 e:SetValue(aux.FALSE)
 c:RegisterEffect(e)
 local function valid(sg,pe,tp)
  local dest=pe:GetValue()==1 and 1-tp or tp
  return Duel.GetLocationCountFromEx(dest,tp,sg,c)>0
 end
 local function group(tp)
  return Duel.GetMatchingGroup(function(mc) return mc:IsReleasable() and filter(mc) end,tp,LOCATION_MZONE,0,nil)
 end
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(selfdesc)
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_SPSUMMON_PROC)
 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE|EFFECT_FLAG_SPSUM_PARAM)
 e1:SetRange(LOCATION_EXTRA)
 e1:SetTargetRange(POS_FACEUP_ATTACK,0)
 e1:SetValue(0)
 e1:SetCondition(function(pe,mc)
  if mc==nil then return true end
  local tp=mc:GetControler()
  return aux.SelectUnselectGroup(group(tp),pe,tp,1,1,valid,0)
 end)
 e1:SetTarget(function(pe,tp,eg,ep,ev,re,r,rp,chk,mc)
  local g=aux.SelectUnselectGroup(group(tp),pe,tp,1,1,valid,1,tp,HINTMSG_RELEASE,nil,nil,true)
  if #g~=1 then return false end
  g:KeepAlive()
  pe:SetLabelObject(g)
  return true
 end)
 e1:SetOperation(function(pe,tp,eg,ep,ev,re,r,rp,mc)
  local g=pe:GetLabelObject()
  if g then
   Duel.Release(g,REASON_COST)
   g:DeleteGroup()
  end
 end)
 c:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetDescription(oppdesc)
 e2:SetTargetRange(POS_FACEUP_ATTACK,1)
 e2:SetValue(1)
 c:RegisterEffect(e2)
end

function s.initial_effect(c)
  c:EnableReviveLimit()
  --cannot link material
  local e0=Effect.CreateEffect(c)
  e0:SetType(EFFECT_TYPE_SINGLE)
  e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
  e0:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
  e0:SetValue(1)
  c:RegisterEffect(e0)
  -- Witch Summon (to either field, by tributing a monster you control)
  local e1,e2,e3 = addWitchProcedure(c,s.sprfilter,aux.Stringid(id,0),aux.Stringid(id,1))

  -- Set ATK/DEF 0.
  local e4 = Effect.CreateEffect(c)
  e4:SetCategory(CATEGORY_DEFCHANGE)
  e4:SetType(EFFECT_TYPE_FIELD)
  e4:SetCode(EFFECT_SET_DEFENSE_FINAL)
  e4:SetRange(LOCATION_MZONE)
  e4:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
  e4:SetTarget(s.defcon)
  e4:SetValue(0)
  c:RegisterEffect(e4)
  local e5=e4:Clone()
  e5:SetCategory(CATEGORY_ATKCHANGE)
  e5:SetCode(EFFECT_SET_ATTACK_FINAL)
  c:RegisterEffect(e5)

  -- GY effect: Special Summon
  local e6=Effect.CreateEffect(c)
  e6:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_COUNTER)
  e6:SetType(EFFECT_TYPE_IGNITION)
  e6:SetCode(EVENT_FREE_CHAIN)
  e6:SetRange(LOCATION_GRAVE)
  e6:SetCountLimit(1,id)
  e6:SetCost(s.sscost)
  e6:SetTarget(s.sstg)
  e6:SetOperation(s.ssop)
  c:RegisterEffect(e6)
end
s.listed_names={CARD_KYOKO_SAKURA}
s.listed_series={0xf72}
s.counter_place_list={COUNTER_SPELL}

-- Filter for Witch Tribute
function s.sprfilter(c)
	return c:IsCode(CARD_KYOKO_SAKURA) and c:GetCounter(COUNTER_SPELL) == 0
end

-- ATK/DEF Condition
function s.defcon(e,c)
	return e:GetHandler():GetLinkedGroup():IsContains(c) and not c:IsSetCard(0xf72)
end

-- GY effect: Special Summon.
function s.sscost(e,tp,eg,ep,ev,re,r,rp,chk)
  local c=e:GetHandler()
  if chk==0 then return c:IsAbleToDeckOrExtraAsCost() end
  Duel.SendtoDeck(c,tp,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.ssfilter(c,e,tp)
  return c:IsCode(CARD_KYOKO_SAKURA) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
    and ((c:IsLocation(LOCATION_EXTRA) and c:IsFaceup() and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0)
    or (not c:IsLocation(LOCATION_EXTRA) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0))
end
function s.sstg(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then
    return Duel.IsExistingMatchingCard(s.ssfilter,tp,LOCATION_HAND+LOCATION_EXTRA+LOCATION_GRAVE,0,1,nil,e,tp)
  end
  Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_EXTRA+LOCATION_GRAVE)
end
function s.ssop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.ssfilter),tp,LOCATION_HAND+LOCATION_EXTRA+LOCATION_GRAVE,0,1,1,nil,e,tp)
    if #g>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0 and g:GetFirst():IsCanAddCounter(COUNTER_SPELL,2) then
      g:GetFirst():AddCounter(COUNTER_SPELL,2)
    end
end
