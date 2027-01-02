--Absolute Life
local s,id=GetID()
local DRAGOON,DOGMA=76263644,17132130
function s.initial_effect(c)
 --Activate by reviving a legal monster and equipping.
 local e1=Effect.CreateEffect(c)
 e1:SetCategory(CATEGORY_EQUIP|CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_ACTIVATE) e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e1:SetTarget(s.target) e1:SetOperation(s.activate) c:RegisterEffect(e1)
 --The equipped monster is unaffected by lower-original-ATK activated opponent monster effects.
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_EQUIP) e2:SetCode(EFFECT_IMMUNE_EFFECT)
 e2:SetValue(s.immval) c:RegisterEffect(e2)
 --Grant the monster's effect only while this exact Equip Spell equips a qualifying monster.
 local e3=Effect.CreateEffect(c)
 e3:SetCategory(CATEGORY_DESTROY|CATEGORY_DAMAGE)
 e3:SetType(EFFECT_TYPE_QUICK_O) e3:SetCode(EVENT_FREE_CHAIN)
 e3:SetRange(LOCATION_MZONE) e3:SetCountLimit(1)
 e3:SetTarget(s.destg) e3:SetOperation(s.desop)
 local e4=Effect.CreateEffect(c)
 e4:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_GRANT)
 e4:SetRange(LOCATION_SZONE)
 e4:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
 e4:SetTarget(s.granttarget) e4:SetLabelObject(e3) c:RegisterEffect(e4)
 --Re-equip from the GY only after the previous equipped monster was Tributed.
 local e5=Effect.CreateEffect(c)
 e5:SetCategory(CATEGORY_EQUIP)
 e5:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e5:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_CARD_TARGET)
 e5:SetCode(EVENT_TO_GRAVE)
 e5:SetCondition(s.eqcon) e5:SetTarget(s.eqtg) e5:SetOperation(s.eqop) c:RegisterEffect(e5)
end
s.listed_names={DRAGOON,DOGMA}
s.listed_series={SET_DESTINY_HERO}
function s.hero(c)
 return c:IsMonster() and (c:IsSetCard(SET_DESTINY_HERO) or c:IsCode(DRAGOON))
end
function s.spfilter(c,e,tp)
 return s.hero(c) and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
function s.thfilter(c) return c:IsCode(DOGMA) and c:IsAbleToHand() end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.spfilter(chkc,e,tp) end
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
 and Duel.IsExistingTarget(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
 local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
 Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
 Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE)
end
function s.eqlimit(e,c) return e:GetLabelObject()==c end
function s.equip(c,tp,tc)
 if not Duel.Equip(tp,c,tc) then return false end
 local el=Effect.CreateEffect(c)
 el:SetType(EFFECT_TYPE_SINGLE) el:SetCode(EFFECT_EQUIP_LIMIT)
 el:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
 el:SetReset(RESET_EVENT|RESETS_STANDARD)
 el:SetValue(s.eqlimit) el:SetLabelObject(tc) c:RegisterEffect(el)
 return true
end
function s.activate(e,tp)
 local c=e:GetHandler() local tc=Duel.GetFirstTarget()
 if not c:IsRelateToEffect(e) or not tc or not tc:IsRelateToEffect(e)
 or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 or Duel.SpecialSummon(tc,0,tp,tp,true,false,POS_FACEUP)==0 then return end
 if not s.equip(c,tp,tc) then return end
 local fg=Duel.GetFieldGroup(tp,LOCATION_MZONE,0)
 local hg=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,nil)
 if #fg>0 and fg:FilterCount(aux.FaceupFilter(Card.IsSetCard,SET_DESTINY_HERO),nil)==#fg and #hg>0
 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  Duel.BreakEffect()
  local sg=hg:Select(tp,1,1,nil)
  if #sg>0 then Duel.SendtoHand(sg,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,sg) end
 end
end
function s.immval(e,te)
 local ec=e:GetHandler():GetEquipTarget()
 local rc=te:GetHandler()
 return ec and rc and rc~=ec and te:IsMonsterEffect() and te:IsActivated()
 and te:GetHandlerPlayer()~=ec:GetControler() and rc:GetBaseAttack()<ec:GetAttack()
end
function s.granttarget(e,tc)
 return tc:IsFaceup() and e:GetHandler():GetEquipTarget()==tc
 and (tc:IsCode(DRAGOON) or (tc:IsSetCard(SET_DESTINY_HERO) and tc:IsLevelAbove(8)))
end
function s.stfilter(c) return c:IsSpellTrap() end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
 local sg=Duel.GetMatchingGroup(s.stfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
 if chk==0 then return #sg>0 end
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,#sg,0,0)
 Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,math.max(0,e:GetHandler():GetBaseAttack()))
end
function s.desop(e,tp)
 local c=e:GetHandler()
 local atk=math.max(0,c:GetBaseAttack())
 local sg=Duel.GetMatchingGroup(s.stfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
 if #sg>0 and Duel.Destroy(sg,REASON_EFFECT)>0 then Duel.Damage(1-tp,atk,REASON_EFFECT) end
end
function s.eqcon(e,tp)
 local c=e:GetHandler() local ec=c:GetPreviousEquipTarget()
 return c:IsPreviousLocation(LOCATION_SZONE) and c:IsReason(REASON_LOST_TARGET) and ec and ec:IsReason(REASON_RELEASE)
end
function s.eqfilter(c) return c:IsFaceup() and s.hero(c) end
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.eqfilter(chkc) end
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
 and Duel.IsExistingTarget(s.eqfilter,tp,LOCATION_MZONE,0,1,nil) end
 Duel.SelectTarget(tp,s.eqfilter,tp,LOCATION_MZONE,0,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
 Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,e:GetHandler(),1,0,0)
end
function s.eqop(e,tp)
 local c=e:GetHandler() local tc=Duel.GetFirstTarget()
 if c:IsRelateToEffect(e) and tc and tc:IsRelateToEffect(e) and s.eqfilter(tc)
 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and c:CheckUniqueOnField(tp) then s.equip(c,tp,tc) end
end
