--Veidos' Ashened Raign
local s,id=GetID()
s.listed_names={8540986,78783557,800000021,900000029}
s.listed_series={0x1a5,0xf29}
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON+CATEGORY_TOKEN)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_CHAINING)
 e1:SetCondition(s.negcon)
 e1:SetTarget(s.negtg)
 e1:SetOperation(s.negop)
 c:RegisterEffect(e1)
end
function s.veidos(c)
 return c:IsFaceup() and c:IsMonster() and (c:IsCode(8540986,78783557,800000021) or c:IsSetCard(0xf29))
end
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
 local tg=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
 return Duel.IsChainNegatable(ev) and re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) and tg and #tg>0
  and Duel.IsExistingMatchingCard(s.veidos,tp,LOCATION_MZONE,0,1,nil)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
 local rc=re:GetHandler()
 if rc:IsDestructable() and rc:IsRelateToEffect(re) then
  Duel.SetOperationInfo(0,CATEGORY_DESTROY,Group.FromCards(rc),1,0,0)
 end
end
function s.ashfilter(c,e,tp)
 return c:IsMonster() and c:IsSetCard(0x1a5) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
  and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup())
end
function s.fusfilter(c)
 return c:IsType(TYPE_FUSION) and c:IsRace(RACE_PYRO)
end
function s.fextra(e,tp,mg)
 return Duel.GetMatchingGroup(Fusion.IsMonsterFilter(Card.IsFaceup),tp,0,LOCATION_MZONE,nil)
end
function s.ownmat(c)
 return c:IsLocation(LOCATION_MZONE) and c:IsAbleToGrave()
end
local params={fusfilter=s.fusfilter,matfilter=s.ownmat,extrafil=s.fextra}
function s.negop(e,tp,eg,ep,ev,re,r,rp)
 local rc=re:GetHandler()
 -- Effects of the card being negated, including Pendulum/Trap monsters, are
 -- distinguished by the type of the activation that was destroyed.
 local monster=re:IsActiveType(TYPE_MONSTER)
 local trap=re:IsActiveType(TYPE_TRAP)
 local spell=re:IsActiveType(TYPE_SPELL)
 if not Duel.NegateActivation(ev) or not rc:IsRelateToEffect(re) then return end
 if Duel.Destroy(rc,REASON_EFFECT)==0 or not Duel.GetOperatedGroup():IsContains(rc) then return end
 Duel.BreakEffect()
 if monster and Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0
  and Duel.IsPlayerCanSpecialSummonMonster(tp,900000029,0,TYPES_TOKEN,0,0,1,RACE_PYRO,ATTRIBUTE_DARK,POS_FACEUP,1-tp) then
  local token=Duel.CreateToken(tp,900000029)
  Duel.SpecialSummon(token,0,tp,1-tp,false,false,POS_FACEUP)
 end
 if trap and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
  local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.ashfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil,e,tp)
  if #g>0 then
   Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
   Duel.SpecialSummon(g:Select(tp,1,1,nil),0,tp,tp,false,false,POS_FACEUP)
  end
 end
 if spell then
  local ft=Fusion.SummonEffTG(params)
  if ft(e,tp,eg,ep,ev,re,r,rp,0) then Fusion.SummonEffOP(params)(e,tp,eg,ep,ev,re,r,rp) end
 end
end
