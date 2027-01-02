RoseCustom=RoseCustom or {}
local R=RoseCustom
R.SET=0x123;R.DRAGON=0x1123;R.BIOME=0x413;R.TOKEN=71645243
R.RESET=RESET_EVENT|RESETS_STANDARD
function R.rose(c) return c:IsSetCard(R.SET) and c:IsMonster() end
function R.family(c) return c:IsMonster() and (c:IsSetCard(R.SET) or c:IsSetCard(R.BIOME)) end
function R.effect(c,typ,code,range,desc,limit,tg,op,con,cost,cat,prop)
 local e=Effect.CreateEffect(c);e:SetType(typ);if code then e:SetCode(code) end;if range then e:SetRange(range) end
 if desc then e:SetDescription(aux.Stringid(c:GetOriginalCode(),desc)) end
 if limit then if limit==true then e:SetCountLimit(1) else e:SetCountLimit(1,limit) end end
 if tg then e:SetTarget(tg) end;if op then e:SetOperation(op) end;if con then e:SetCondition(con) end;if cost then e:SetCost(cost) end
 if cat then e:SetCategory(cat) end;if prop then e:SetProperty(prop) end;c:RegisterEffect(e);return e
end
function R.tokenok(tp)
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsPlayerCanSpecialSummonMonster(tp,R.TOKEN,R.SET,TYPE_MONSTER|TYPE_NORMAL|TYPE_TOKEN,800,800,2,RACE_PLANT,ATTRIBUTE_DARK,POS_FACEUP_ATTACK)
end
function R.token(tp) if R.tokenok(tp) then return Duel.SpecialSummon(Duel.CreateToken(tp,R.TOKEN),0,tp,tp,false,false,POS_FACEUP_ATTACK)>0 end return false end
function R.sync(c) Synchro.AddProcedure(c,nil,1,1,Synchro.NonTuner(function(tc) return tc:IsRace(RACE_PLANT|RACE_DRAGON) end),1,99);c:EnableReviveLimit() end
function R.lv(tc,c,n,temporary)
 local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_SINGLE);e:SetCode(EFFECT_UPDATE_LEVEL);e:SetValue(n);e:SetReset(R.RESET|(temporary and RESET_PHASE|PHASE_END or 0));tc:RegisterEffect(e)
end
function R.spf(tc,e,tp) return R.rose(tc) and (not tc:IsLocation(LOCATION_REMOVED) or tc:IsFaceup()) and tc:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function R.edlock(e,tp)
 local ef=Effect.CreateEffect(e:GetHandler());ef:SetType(EFFECT_TYPE_FIELD);ef:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON);ef:SetProperty(EFFECT_FLAG_PLAYER_TARGET);ef:SetTargetRange(1,0);ef:SetTarget(function(_,tc) return tc:IsLocation(LOCATION_EXTRA) and not tc:IsType(TYPE_SYNCHRO) end);ef:SetReset(RESET_PHASE|PHASE_END);Duel.RegisterEffect(ef,tp)
end
